<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\HiddenType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class CustomerType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('first_name', TextType::class, [
                'label' => 'First name',
                'attr' => ['maxlength' => 100],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 100)],
            ])
            ->add('last_name', TextType::class, [
                'label' => 'Last name',
                'attr' => ['maxlength' => 100],
                'constraints' => [new Assert\NotBlank(), new Assert\Length(max: 100)],
            ])
            ->add('employee_id', ChoiceType::class, [
                'label' => 'Designated salesperson',
                'placeholder' => 'Select salesperson',
                'choices' => array_keys($options['salespeople']),
                'choice_label' => fn($id) => $options['salespeople'][$id],
                'constraints' => [new Assert\NotBlank()],
            ]);

        if ($options['editing']) {
            $builder->add('version', HiddenType::class, [
                'constraints' => [new Assert\NotBlank()],
            ]);
        }
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
            'editing' => false,
        ]);

        $resolver->setRequired('salespeople');

        $resolver->setAllowedTypes('editing', 'bool');
        $resolver->setAllowedTypes('salespeople', 'array');
    }
}
