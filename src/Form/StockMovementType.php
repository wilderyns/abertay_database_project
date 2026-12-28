<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class StockMovementType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('action', ChoiceType::class, [
                'label' => 'Operation',
                'choices' => [
                    'Receive stock' => 'receive',
                    'Reduce stock' => 'reduce',
                    'Transfer stock' => 'transfer',
                ],
                'constraints' => [new Assert\NotBlank()],
            ])
            ->add('product_id', ChoiceType::class, [
                'label' => 'Product',
                'placeholder' => 'Select product',
                'choices' => array_keys($options['products']),
                'choice_label' => fn($id) => $options['products'][$id],
                'constraints' => [new Assert\NotBlank()],
            ])
            ->add('warehouse_id', ChoiceType::class, [
                'label' => 'Warehouse',
                'placeholder' => 'Select warehouse',
                'choices' => array_keys($options['warehouses']),
                'choice_label' => fn($id) => $options['warehouses'][$id],
                'constraints' => [new Assert\NotBlank()],
            ])
            ->add('destination_id', ChoiceType::class, [
                'label' => 'Destination warehouse',
                'placeholder' => 'Select destination',
                'choices' => array_keys($options['warehouses']),
                'choice_label' => fn($id) => $options['warehouses'][$id],
                'required' => false,
                'help' => 'Required for transfers only.',
            ])
            ->add('quantity', TextType::class, [
                'label' => 'Quantity',
                'attr' => [
                    'inputmode' => 'numeric',
                    'maxlength' => 10,
                    'pattern' => '[1-9][0-9]{0,9}',
                ],
                'constraints' => [
                    new Assert\NotBlank(),
                    new Assert\Regex(pattern: '/^[1-9][0-9]{0,9}$/D', message: 'Enter a positive whole number.'),
                ],
            ]);
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
        ]);

        $resolver->setRequired(['products', 'warehouses']);

        $resolver->setAllowedTypes('products', 'array');
        $resolver->setAllowedTypes('warehouses', 'array');
    }
}
