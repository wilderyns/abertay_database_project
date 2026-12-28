<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\DateType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class DepartmentAssignmentType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('department_id', ChoiceType::class, [
                'label' => 'Department',
                'placeholder' => 'Select department',
                'choices' => $options['departments'],
                'constraints' => [new Assert\NotBlank()],
            ])

            ->add('start_date', DateType::class, [
                'label' => 'Assignment date',
                'widget' => 'single_text',
                'input' => 'string',
                'attr' => [
                    'min' => $options['employment_start'],
                    'max' => date('Y-m-d'),
                ],
                'constraints' => [
                    new Assert\NotBlank(),
                    new Assert\Date(),
                    new Assert\GreaterThanOrEqual(
                        value: $options['employment_start'],
                        message: 'Assignment cannot precede employment.',
                    ),
                    new Assert\LessThanOrEqual(value: date('Y-m-d'), message: 'Assignment cannot be in the future.'),
                ],
            ]);
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
        ]);

        $resolver->setRequired(['departments', 'employment_start']);

        $resolver->setAllowedTypes('departments', 'array');
        $resolver->setAllowedTypes('employment_start', 'string');
    }
}
