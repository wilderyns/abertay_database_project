<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\DateType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class DepartmentManagerType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('employee_id', ChoiceType::class, [
                'label' => 'Employee',
                'placeholder' => 'Select employee',
                'choices' => $options['employees'],
                'constraints' => [new Assert\NotBlank()],
            ])
            ->add('start_date', DateType::class, [
                'label' => 'Appointment date',
                'widget' => 'single_text',
                'input' => 'string',
                'attr' => ['max' => date('Y-m-d')],
                'constraints' => [
                    new Assert\NotBlank(),
                    new Assert\Date(),
                    new Assert\LessThanOrEqual(value: date('Y-m-d'), message: 'Appointment cannot be in the future.'),
                ],
            ]);
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
        ]);

        $resolver->setRequired('employees');
        $resolver->setAllowedTypes('employees', 'array');
    }
}
